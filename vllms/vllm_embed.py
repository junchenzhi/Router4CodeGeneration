

import os
import subprocess
import logging


logger = logging.getLogger(__name__)


def start_vllm_server(
    model_path: str = "models/gte-Qwen2-7B-instruct",
    port: int = 8000,
    server_name: str = "gte-Qwen2-7B-instruct",
    host: str = "0.0.0.0",
    gpu_memory_utilization: float = 0.9,
    cuda_device: int = 0,
    log_file: str = "vllm_embed_server.log"
) -> subprocess.Popen:
    
    cmd = [
        "python", "-m", "vllm.entrypoints.openai.api_server",
        "--model", model_path,
        "--task", "embed",
        "--trust-remote-code",
        "--port", str(port),
        "--served-model-name", server_name,
        "--host", host,
        "--gpu-memory-utilization", str(gpu_memory_utilization),        
    ]

    env = os.environ.copy()
    if cuda_device is not None:
        env["CUDA_VISIBLE_DEVICES"] = str(cuda_device)

    logger.info(f"Starting server: {' '.join(cmd)}")
    with open(log_file, "w") as f:
        process = subprocess.Popen(
            cmd,
            env=env,
            stdout=f,
            stderr=subprocess.STDOUT
        )
    return process

if __name__ == "__main__":
    print("Starting vLLM embedding server...")
    start_vllm_server()