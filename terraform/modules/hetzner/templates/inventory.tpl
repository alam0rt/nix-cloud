[all]
${connection_strings_master}
${connection_strings_worker}

[kube_control_plane]
${list_master}

[etcd]
${list_master}

[kube_node]
${list_worker}

[k8s_cluster:children]
kube_control_plane
kube_node

[k8s_cluster:vars]
network_id=${network_id}
nix run github:nix-community/nixos-anywhere -- --flake .#hetzner-cloud-aarch64
