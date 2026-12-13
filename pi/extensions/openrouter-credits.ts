/**
 * OpenRouter credits
 *
 * Shows the remaining OpenRouter credit in the footer and adds a /credits
 * command with the full breakdown. Reads GET {baseUrl}/credits, which reports
 * the account's granted credits and lifetime usage, using the same credential
 * Pi uses for OpenRouter chat requests.
 *
 * Refreshes on session start, on turn end (throttled to one request per 20s),
 * on agent_settled (forced), and on /credits (forced).
 *
 * Footer:  OR $9.42
 * Command: /credits
 */

import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

const PROVIDER_ID = "openrouter";
const STATUS_KEY = "openrouter-credits";
const DEFAULT_BASE_URL = "https://openrouter.ai/api/v1";
const MIN_REFRESH_MS = 20_000;
const TIMEOUT_MS = 10_000;

interface Credits {
	total: number;
	used: number;
	remaining: number;
}

let lastFetch = 0;

function money(value: number): string {
	return `${value < 0 ? "-" : ""}$${Math.abs(value).toFixed(2)}`;
}

async function readCredits(ctx: ExtensionContext): Promise<Credits | undefined> {
	const auth = await ctx.modelRegistry.getProviderAuth(PROVIDER_ID);
	const apiKey = auth?.auth.apiKey;
	if (!apiKey) return undefined;

	const baseUrl = (auth?.auth.baseUrl ?? DEFAULT_BASE_URL).replace(/\/+$/, "");
	const headers: Record<string, string> = { Authorization: `Bearer ${apiKey}` };
	for (const [name, value] of Object.entries(auth?.auth.headers ?? {})) {
		if (typeof value === "string") headers[name] = value;
	}

	const response = await fetch(`${baseUrl}/credits`, {
		headers,
		signal: AbortSignal.timeout(TIMEOUT_MS),
	});
	if (!response.ok) throw new Error(`OpenRouter /credits returned HTTP ${response.status}`);

	const body = (await response.json()) as {
		data?: { total_credits?: unknown; total_usage?: unknown };
	};
	const total = Number(body.data?.total_credits);
	const used = Number(body.data?.total_usage);
	if (!Number.isFinite(total) || !Number.isFinite(used)) {
		throw new Error("OpenRouter /credits returned unexpected data");
	}

	return { total, used, remaining: total - used };
}

function renderStatus(ctx: ExtensionContext, credits: Credits): string {
	const theme = ctx.ui.theme;
	const color = credits.remaining <= 0 ? "error" : credits.remaining < 5 ? "warning" : "success";
	return theme.fg("dim", "OR ") + theme.fg(color, money(credits.remaining));
}

/** Refresh the footer entry; a network blip keeps the last known value. */
async function updateStatus(ctx: ExtensionContext, force = false): Promise<void> {
	if (!force && Date.now() - lastFetch < MIN_REFRESH_MS) return;
	lastFetch = Date.now();
	try {
		const credits = await readCredits(ctx);
		ctx.ui.setStatus(STATUS_KEY, credits ? renderStatus(ctx, credits) : undefined);
	} catch {
		// Leave the previous status in place.
	}
}

export default function (pi: ExtensionAPI) {
	pi.on("session_start", async (_event, ctx) => {
		if (ctx.hasUI) await updateStatus(ctx, true);
	});

	pi.on("turn_end", async (_event, ctx) => {
		if (ctx.hasUI) await updateStatus(ctx);
	});

	// Final idle boundary: refresh even if the throttled turn_end fetch just ran,
	// so the footer is exact whenever Pi hands control back (including on abort).
	pi.on("agent_settled", async (_event, ctx) => {
		if (ctx.hasUI) await updateStatus(ctx, true);
	});

	pi.registerCommand("credits", {
		description: "Show remaining OpenRouter credit",
		handler: async (_args, ctx) => {
			try {
				const credits = await readCredits(ctx);
				if (!credits) {
					ctx.ui.notify(
						`OpenRouter is not configured. Use /login ${PROVIDER_ID} or set OPENROUTER_API_KEY.`,
						"warning",
					);
					return;
				}
				lastFetch = Date.now();
				ctx.ui.setStatus(STATUS_KEY, renderStatus(ctx, credits));
				ctx.ui.notify(
					`OpenRouter: ${money(credits.remaining)} left · used ${money(credits.used)} of ${money(credits.total)}`,
					credits.remaining <= 0 ? "error" : "info",
				);
			} catch (error) {
				ctx.ui.notify(
					`Could not read OpenRouter credits: ${error instanceof Error ? error.message : String(error)}`,
					"error",
				);
			}
		},
	});
}
