# Cross-Environment Evaluation

Cross-environment eval checks whether skills learned in one environment still
help policy generation in another. The learned skill code is used as planner
context, not imported as a module. See [setup.md](setup.md) for the
`capx-baseline/` and Robosuite environments.

## Robosuite

Robosuite transfer uses the CaP-X baseline runner with the LIBERO iter050 skill
library preserved at `capx-baseline/skill_libraries/libero_iter050.json`.

Release configs live in:

```text
capx-baseline/env_configs/robosuite_7task_10trial_compare/
```

Each `*_rats_iter050.yaml` config loads the frozen LIBERO skill library in
planner mode. Start the OpenRouter proxy for skill selection as described in
[Model Proxy](../capx-baseline/README.md#model-proxy). Run all seven tasks with
five environment seeds per invocation, repeated independently ten times
(50 trials per task and condition):

```bash
cd capx-baseline
source .venv-robosuite/bin/activate

(
  set -e
  for run in {1..10}; do
    for task in cube_lifting cube_restack cube_stack nut_assembly \
                spill_wipe two_arm_handover two_arm_lift; do
      for condition in no_rats rats_iter050; do
        python -m capx.envs.launch \
          --config-path "env_configs/robosuite_7task_10trial_compare/${task}_${condition}.yaml" \
          --model google/gemini-3.1-pro-preview \
          --total-trials 5 \
          --output-dir "outputs/robosuite_compare/run${run}/${task}_${condition}"
      done
    done
  done
)
```

Each invocation uses seeds 1–5; keep `--total-trials 5` to repeat those same
seeds. Use a fresh output directory for a new evaluation. Score task success
using `Task Completed` in the trial summaries.

## Real World

Real-world transfer lives in `capx-baseline/env_configs/real/`. First read
[../capx-baseline/docs/real-franka.md](../capx-baseline/docs/real-franka.md) and
bring up the Franka Panda with `robots_realtime`. The setup needs calibrated
metric-depth camera extrinsics plus the usual SAM3, Contact-GraspNet, and
PyRoKi servers.

Run the three release configs:

```bash
cd capx-baseline
source .venv-libero/bin/activate

python -m capx.envs.launch --config-path env_configs/real/real.yaml
python -m capx.envs.launch --config-path env_configs/real/real_libero.yaml
python -m capx.envs.launch --config-path env_configs/real/real_molmospace.yaml
```

`real_libero.yaml` loads `skill_libraries/libero_iter050.json`.
`real_molmospace.yaml` loads `skill_libraries/molmospace_formula_play.json`.
