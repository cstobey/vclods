literate_source 'heredoc style expansion: $((6*7)) and $(echo a command)'
echo 'from stdin: ${INPUT_DIR##*/}' | literate_source
echo "url encoded: $(printf 'a b&c/d' | urlen)"
