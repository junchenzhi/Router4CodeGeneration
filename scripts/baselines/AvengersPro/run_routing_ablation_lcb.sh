#!/bin/bash

export OMP_NUM_THREADS=1
export MKL_NUM_THREADS=1
export OPENBLAS_NUM_THREADS=1

# 定义种子数组
seeds=(42 999 2024 2025 3407)


# 生成0到1之间，步长为0.05的performance_weight值数组（共21个值）
for seed in "${seeds[@]}"; do
    for i in $(seq 0 20); do
        # 使用awk计算浮点数，避免依赖bc
        perf_weight=$(awk "BEGIN {printf \"%.2f\", $i * 0.05}")
        cost_sensitivity=$(awk "BEGIN {printf \"%.2f\", 1 - ($i * 0.05)}")
        
        echo "Running routing for seed: $seed, performance_weight: $perf_weight, cost_sensitivity: $cost_sensitivity"
        
        # 运行路由实验，直接通过命令行参数传递performance_weight和cost_sensitivity
        python -m baselines.AvengersPro.balance_cluster_router \
            --config "baselines/AvengersPro/config/standard_balance_test_config_seed${seed}.json" \
            --output "baselines/AvengersPro/logs_lcb/standard_balance_test_${seed}_pw${perf_weight}.json" \
            --performance_weight "$perf_weight" \
            --cost_sensitivity "$cost_sensitivity"
        
        if [ $? -eq 0 ]; then
            echo "Successfully ran routing for seed: $seed, performance_weight: $perf_weight, cost_sensitivity: $cost_sensitivity"
        else
            echo "Failed to run routing for seed: $seed, performance_weight: $perf_weight, cost_sensitivity: $cost_sensitivity"
        fi
    done
done

echo "Routing execution completed for all seeds and performance weights."