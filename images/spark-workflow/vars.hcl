variable "UPSTREAM_TAG" {
  # renovate: datasource=gitlab-tags depName=bmds/planungs-und-genehmigungsbeschleunigung/spark-workflow registryUrl=https://gitlab.opencode.de
  default = "v0.3.1"
}
variable "UPSTREAM_COMMIT" {
  default = "a028bd09c44e798442502ca1f6d342a905af9349"
}
