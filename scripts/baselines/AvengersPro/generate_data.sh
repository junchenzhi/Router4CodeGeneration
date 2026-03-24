#!/bin/bash

# Generate data for different seeds
seeds=(42 999 2024 2025 3407)


for seed in "${seeds[@]}"; do
    echo "Generating data for seed: $seed"
    
    python -m baselines.adaptors.avengerspro_adaptor \
        --config config/baseline_config_performance_cost.yaml \
        --output-dir baselines/AvengersPro/data_pc \
        --seed $seed \
        --split-ratio 0.7
    
    if [ $? -eq 0 ]; then
        echo "Successfully generated data for seed: $seed"
    else
        echo "Failed to generate data for seed: $seed"
    fi
done

echo "Data generation completed for all seeds."