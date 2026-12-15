{
  config,
  lib,
  pkgs,
  ...
}: {
  options.my.features.llm.enable = lib.mkEnableOption "local LLM inference server (llama.cpp)";

  config = lib.mkIf config.my.features.llm.enable {
    services = {
      llama-cpp = {
        enable = true;
        # Build with CUDA only on hosts with an NVIDIA GPU; other hosts get the
        # CPU build instead of pulling in the CUDA toolchain.
        package =
          if config.my.hardware.nvidia.enable
          then pkgs.unstable.llama-cpp-cuda
          else pkgs.unstable.llama-cpp;
        settings = {
          # TODO: Remove once 9931 is the default port
          port = 9931;

          # GPU offload is deliberately not configured (no n-gpu-layers). With it
          # unset, --fit (on by default) checks free VRAM at load time and places
          # any layers that don't fit in system RAM instead of failing to load.

          # Keep at most two models loaded (LRU eviction); the default of 4 can
          # exhaust VRAM
          models-max = 2;
          # Free VRAM after 30 minutes idle; reloads on the next request
          sleep-idle-seconds = 1800;

          # Context window in tokens. Fixed so --fit offloads layers to RAM
          # rather than shrinking the context when VRAM is tight
          ctx-size = 65536;
          # Store the KV cache as 8-bit instead of 16-bit, roughly halving its
          # memory use with negligible quality loss. A quantized V cache
          # requires flash attention, which is enabled automatically (-fa auto)
          cache-type-k = "q8_0";
          cache-type-v = "q8_0";

          # Enable MCP (Model Context Protocol) proxy to connect the LLM UI
          # to MCP servers (e.g., for tool use, file access, etc.)
          ui-mcp-proxy = true;
        };
      };
    };
  };
}
