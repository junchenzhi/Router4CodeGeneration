
# AvengersPro Algorithm Reproduction Guide

This guide provides instructions for reproducing the AvengersPro algorithm within the LLMRouterBench framework. AvengersPro is a test-time routing framework that ensembles large language models of varying capacities and efficiencies to achieve optimal trade-offs between performance and cost.

---

## 1. Environment Setup

### 1.1 Main Runtime Environment

```bash
conda create -n llmrouter python=3.10
conda activate llmrouter
cd baselines/AvengersPro
pip install -r requirements.txt
```

### 1.2 vLLM Embedding Service Environment

AvengersPro requires an embedding service to generate semantic vectors for queries, which requires a separate vLLM environment:

```bash
conda create -n vllm_env python=3.10
conda activate vllm_env
cd vllms
pip install -r requirements.txt
```

Additionally, you need to first download the embedding model `gte-Qwen2-7B-instruct` from Hugging Face to the local directory `models/gte-Qwen2-7B-instruct`.

---

## 2. Data Preparation

Download the benchmark test data to the `results/bench/` directory from the following links:

| Platform | Link |
|----------|------|
| Baidu Pan | https://pan.baidu.com/s/1bfa_eX3bhuo7wgNlD_dbpA?pwd=mmbf (password: mmbf) |
| Google Drive | https://drive.google.com/file/d/12pupoZDjqziZ2JPspH60MCC8fdXWgnX1/view?usp=drive_link |
| Hugging Face | https://huggingface.co/datasets/NPULH/LLMRouterBench |

After downloading, extract the data. The final directory structure should look similar to:

```
results/
  └── bench/
      ├── aime/
      ├── bbh/
      ├── humaneval/
      ├── livecodebench/
      ├── mmlu_pro/
      └── ...
```

---

## 3. Generate Data for AvengersPro Algorithm

Run the script `scripts/baselines/AvengersPro/generate_data.sh`, which will generate data into the `baselines/AvengersPro/data_pc` directory according to the configuration file.

This script will generate training and test data for multiple random seeds (42, 999, 2024, 2025, 3407) with a 7:3 train-test split ratio.

If you need to modify the datasets, edit the `baseline: filters: datasets:` list in the configuration file `config/baseline_config_performance_cost.yaml`.

For example, to use the LiveCodeBench dataset, you can configure it like this:

```yaml
filters:
  datasets: [
    'livecodebench', 
    # 'swe-bench', 
  ]
```

Example of the generated data directory structure:

```
baselines/AvengersPro/data_pc/
├── seed42_split0.7/
│   ├── train.jsonl
│   ├── test.jsonl
│   └── baseline_scores.json
├── seed999_split0.7/
├── seed2024_split0.7/
├── seed2025_split0.7/
└── seed3407_split0.7/
```

---

## 4. Run AvengersPro Algorithm

### 4.1 Start vLLM Server

Before running AvengersPro, make sure the vLLM embedding service is started:

```bash
conda activate vllm_env
cd vllms
python ./vllms/vllm_embed.py
```

### 4.2 Run Routing Algorithm

**Note**: Ensure that the data in `baselines/AvengersPro/data_pc` corresponds to the dataset used in Step 3 when generating the data.

If you configured LiveCodeBench dataset in Step 3, run:

```bash
conda activate llmrouter
bash scripts/baselines/AvengersPro/run_routing_ablation_lcb.sh
```

If you configured SWE-Bench dataset in Step 3, run:

```bash
conda activate llmrouter
bash scripts/baselines/AvengersPro/run_routing_ablation_swe.sh
```

These scripts will iterate through different random seeds and different performance weights (from 0 to 1, step 0.05) to run routing experiments separately.

The final results are saved in the corresponding log directories:
- LiveCodeBench results: `baselines/AvengersPro/logs_lcb/`
- SWE-Bench results: `baselines/AvengersPro/logs_swe/`

Result file naming format: `standard_balance_test_{seed}_pw{performance_weight}.json`

