This repository contains my experiments in testing provisioning of immutable systems, to verify their robustness and capability to run with minimal maintenance. I am focusing on Fedora CoreOS.

I choose Incus (which relies on QEMU) as it provides REST APIs to manage virtual machines, as well as a Terraform provider.

# Requirements

- [Incus](https://linuxcontainers.org/incus/)
- [OpenTofu](https://opentofu.org/) (or Terraform)

# Setup

1. Download [Fedora CoreOS](https://fedoraproject.org/coreos/) ISO under `infra/fcos/fedora-coreos.iso`
2. Run `tools/custom-iso.sh`

# Run 

## OpenTofu

- Provision: `tofu -chdir=infra/ apply`.
- Destroy: `tofu -chdir=infra/ destroy`.

## Test suite

Run `uv run pytest`.

# Monitor

```bash
incus console local:instance1 --type=vga --project=pinguino-testa-dura
```

# Common issues

## DHCP not working

Add the `dhcp` service to FedoraWorkstation zone:

```bash
for service in dhcp dhcpv6 dhcpv6-client
do
    sudo firewall-cmd --zone=FedoraWorkstation --add-service=$service --permanent
done
```

## Resources not deleted

```bash
incus query -X DELETE "/1.0/projects/pinguino-testa-dura?force=1"
```

# Maintenance

```bash
./tools/gitignore.sh
```