resource "helm_release" "argocd"{
    name                = "argocd"
    repository          = "https://argoproj.github.io/argo-helm"
    chart               = "argo-cd"
    version             = "10.20.14" 
    create_namespace    = true           
}