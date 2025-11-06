# Terragrunt

* [Install](https://terragrunt.gruntwork.io/docs/getting-started/install/)
* [CLI Reference](https://terragrunt.gruntwork.io/docs/reference/cli-options/)
* Enable Auto Complete (`.bashrc`)
```
  complete -C /usr/local/bin/terragrunt terragrunt
```

## Configuring for Plan for Terragrunt
* Create blank `terragrunt.hcl` in each plan
```
 touch terragrunt.hcl
```

## Stacks
* [Stacks](https://terragrunt.gruntwork.io/docs/features/stacks/)
* Enable Experiment mode
```
  export TG_EXPERIMENT_MODE='true'
```
```
terragrunt stack run plan    | terragrunt run --all plan
terragrunt stack run apply   | terragrunt run --all apply
terragrunt stack run destroy | terragrunt run --all destroy

terragrunt stack output      | terragrunt run --all output
```

## Running Terragrunt
https://terragrunt.gruntwork.io/docs/reference/cli-options/#commands

* Plan (in dir)
```
   terragrunt run plan
```
* Plan / all
```
   terragrunt run-all plan
```
### Provisioning all stacks

If you want to provision all the stacks in this repository, you can do the following:

1. Generate all units for all stacks from the root of the repository.

   ```bash
   terragrunt stack generate
   ```

2. Plan all units.

   ```bash
   terragrunt run --all plan
   ```

3. Apply all units.

   ```bash
   terragrunt run --all apply
   ```

## Known issues with Stack /Plans to run-all correctly
https://github.com/gruntwork-io/terragrunt/issues/3181#issuecomment-2492011431

```bash
terragrunt run-all --terragrunt-exclude-dir . plan | apply

```

```
clear && terragrunt stack generate && terragrunt apply --all
```