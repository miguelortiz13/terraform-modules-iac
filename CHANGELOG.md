# Changelog

## [0.6.1](https://github.com/miguelortiz13/terraform-modules-iac/compare/v0.6.0...v0.6.1) (2026-12-14)


### Bug Fixes

* **azure:** workload_profile_name en apps y jobs; el entorno espera a sus storages ([#23](https://github.com/miguelortiz13/terraform-modules-iac/issues/23)) ([6da1286](https://github.com/miguelortiz13/terraform-modules-iac/commit/6da12867c982a66debf3757e98cfc2f3b1311780))

## [0.6.0](https://github.com/miguelortiz13/terraform-modules-iac/compare/v0.5.0...v0.6.0) (2026-12-14)


### Features

* **azure:** entorno interno de Container Apps y SQL sin acceso público ([#21](https://github.com/miguelortiz13/terraform-modules-iac/issues/21)) ([07908d8](https://github.com/miguelortiz13/terraform-modules-iac/commit/07908d83a14fa5b3e35131a845c9742a4123fb61))

## [0.5.0](https://github.com/miguelortiz13/terraform-modules-iac/compare/v0.4.0...v0.5.0) (2026-12-14)


### Features

* **azure:** stacks web-api, worker y web-completa con tiers, y colas en storage-account ([#18](https://github.com/miguelortiz13/terraform-modules-iac/issues/18)) ([295f637](https://github.com/miguelortiz13/terraform-modules-iac/commit/295f6377a48ae5085724a93fb56b5e8128d4ca24))

## [0.4.0](https://github.com/miguelortiz13/terraform-modules-iac/compare/v0.3.0...v0.4.0) (2026-11-05)


### Features

* **github:** módulo repository-baseline (Dependabot y protección de la rama principal) ([#14](https://github.com/miguelortiz13/terraform-modules-iac/issues/14)) ([8663281](https://github.com/miguelortiz13/terraform-modules-iac/commit/8663281fb21cfa4193050ff0bfae1ecdae8e5e7e))

## [0.3.0](https://github.com/miguelortiz13/terraform-modules-iac/compare/v0.2.0...v0.3.0) (2026-10-15)


### Features

* **aws:** módulos account, scp-baseline y budget para gobierno en AWS ([#10](https://github.com/miguelortiz13/terraform-modules-iac/issues/10)) ([b28ba34](https://github.com/miguelortiz13/terraform-modules-iac/commit/b28ba34113176a172ed1998e57ae0cc0624f8508))

## [0.2.0](https://github.com/miguelortiz13/terraform-modules-iac/compare/v0.1.0...v0.2.0) (2026-10-08)


### ⚠ BREAKING CHANGES

* **subscription,budget:** subscription.management_group_id pasa a management_group_name; budget necesita scope_type = "resource_group" para presupuestos de grupo.

### Features

* **workflow:** plan sin aprobación y apply con environment protegido ([#8](https://github.com/miguelortiz13/terraform-modules-iac/issues/8)) ([8da1504](https://github.com/miguelortiz13/terraform-modules-iac/commit/8da1504e27fee26ddfbe1664265af963b86b3dfd))


### Bug Fixes

* **ci:** fija terraform-docs v0.24.0 en la verificación de README ([#6](https://github.com/miguelortiz13/terraform-modules-iac/issues/6)) ([49c843f](https://github.com/miguelortiz13/terraform-modules-iac/commit/49c843fdc7688fb2958f684bc25e37795f407134))
* **subscription,budget:** valores conocidos en el plan ([#7](https://github.com/miguelortiz13/terraform-modules-iac/issues/7)) ([9473541](https://github.com/miguelortiz13/terraform-modules-iac/commit/9473541d995021b39f35fd5aa97e6c9aedaf5010))

## 0.1.0 (2026-10-08)

### Features

* Módulos de Azure: `naming`, `resource-group`, `budget`, `log-analytics`, `user-assigned-identity`, `storage-account`, `key-vault`, `static-web-app`, `container-app-environment`, `container-app`, `container-app-job`, `mssql-serverless-free`, `function-app-flex`, `tfstate-backend`, `subscription` y `policy-baseline`.
* Workflow reutilizable `terraform-azure.yml` para los proyectos (plan en PR, apply en `main`, OIDC).
* Estándares de nombres, etiquetas, proyectos, módulos, versionado y costos.
* Ejemplo `examples/azure/app-capa-gratuita`.
