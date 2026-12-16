target "default" {
  context = "images/spark-workflow"
  dockerfile = "modul-einwendungsmanagement/Dockerfile"
  args = {
    UPSTREAM_REPO   = "https://gitlab.opencode.de/bmds/planungs-und-genehmigungsbeschleunigung/spark-workflow"
    UPSTREAM_TAG    = UPSTREAM_TAG
    UPSTREAM_COMMIT = UPSTREAM_COMMIT
  }
  platforms = ["linux/amd64"]
  tags = ["ghcr.io/plainimages/spark-workflow/modul-einwendungsmanagement:${UPSTREAM_TAG}"]
}
