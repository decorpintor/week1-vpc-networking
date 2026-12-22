#!/usr/bin/env python3

import ipaddress
import re
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent
TFVARS = ROOT / "terraform.tfvars"

REQUIRED = {
    "vpc_a_cidr",
    "vpc_b_cidr",
    "subnet_a_cidr",
    "subnet_b_cidr",
}


def load_cidrs(path):
    content = path.read_text(encoding="utf-8")

    values = {}

    for key in REQUIRED:
        pattern = rf'^\s*{key}\s*=\s*"([^"]+)"\s*(?:#.*)?$'

        matches = re.findall(
            pattern,
            content,
            flags=re.MULTILINE,
        )

        if len(matches) != 1:
            raise ValueError(
                f"Expected exactly one assignment for {key}"
            )

        values[key] = ipaddress.IPv4Network(
            matches[0],
            strict=True,
        )

    return values


def validate(values):
    errors = []

    vpc_a = values["vpc_a_cidr"]
    vpc_b = values["vpc_b_cidr"]

    subnet_a = values["subnet_a_cidr"]
    subnet_b = values["subnet_b_cidr"]

    if vpc_a.overlaps(vpc_b):
        errors.append("VPC-A and VPC-B CIDRs overlap.")

    if not subnet_a.subnet_of(vpc_a):
        errors.append("Subnet-A is outside VPC-A.")

    if not subnet_b.subnet_of(vpc_b):
        errors.append("Subnet-B is outside VPC-B.")

    if subnet_a.prefixlen > 28:
        errors.append("Subnet-A is smaller than AWS /28 minimum.")

    if subnet_b.prefixlen > 28:
        errors.append("Subnet-B is smaller than AWS /28 minimum.")

    for name, network in values.items():
        if name.startswith("vpc_"):
            if not 16 <= network.prefixlen <= 28:
                errors.append(
                    f"{name} must have a prefix between /16 and /28."
                )

    return errors


def main():
    try:
        values = load_cidrs(TFVARS)
        errors = validate(values)

    except (ValueError, OSError) as exc:
        print(f"CIDR validation failed: {exc}")
        return 1

    if errors:
        print("CIDR validation failed:")

        for error in errors:
            print(f"  - {error}")

        return 1

    print("CIDR validation passed.")

    for name, network in sorted(values.items()):
        print(f"  {name}: {network}")

    return 0


if __name__ == "__main__":
    sys.exit(main())
