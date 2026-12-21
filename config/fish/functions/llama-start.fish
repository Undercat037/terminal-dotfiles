function llama-start
    llama-server \
        -hf synthetic0x/Qwen4-35B-A3B-Heretic-GGUF:SMX3_XL \
        --lazy-mode auto \
        -ngl 99 \
        --fit off \
        --no-mmproj \
        -ot "token_embd\.weight=CPU,\.ffn_.*_exps\.=CPU" \
        -c 65536 \
        -ctk q8_0 \
        -ctv q8_0 \
        --flash-attn on \
        --jinja \
        --port 11434 \
        --alias "Qwen4-35B-A3B-Heretic-GGUF:SMX3_XL" \
        -np 1 | tee ~/.tmp/llama-server.log &
    disown 2>/dev/null
end
