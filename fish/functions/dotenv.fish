function dotenv --description 'Load KEY=value pairs from a .env file'
    set -l file .env
    set -q argv[1]; and set file $argv[1]
    test -r $file; or begin
        echo "dotenv: cannot read $file" >&2
        return 1
    end

    for line in (string split \n < $file)
        # Skip blank lines and comments.
        string match -qr '^[[:space:]]*(#|$)' -- $line; and continue

        # Tolerate the common `export KEY=value` spelling.
        string match -qr '^[[:space:]]*export[[:space:]]+' -- $line
        and set line (string replace -r '^[[:space:]]*export[[:space:]]+' '' -- $line)

        # Split on the first `=` only; ignore lines that aren't assignments.
        set -l kv (string split -m1 = -- $line)
        test (count $kv) -eq 2; or continue

        set -l k (string trim -- $kv[1])
        set -l v (string trim -- $kv[2])

        # Strip one matching pair of surrounding quotes.
        set v (string replace -r '^(["\'])(.*)\1$' '$2' -- $v)

        test -n "$k"; or continue
        set -gx $k $v
    end
end
