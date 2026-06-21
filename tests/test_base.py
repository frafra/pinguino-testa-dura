#!/usr/bin/env python3

import pytest
import tftest
import pyinfra.api
import pyinfra.api.operations
from pyinfra.api.operation import add_op
from pyinfra.api.connect import connect_all
from pyinfra.operations import server

import shutil

tf_binary = any(shutil.which(cmd) for cmd in ("tofu", "terraform"))


@pytest.fixture(scope="module", autouse=True)
def tf():
    tf = tftest.TerraformTest(tfdir="./infra", binary="tofu")
    tf.setup(use_cache=False, cleanup_on_exit=False)
    yield tf
    tf.destroy(auto_approve=True)


def test_provisioning(tf):
    tf.apply(auto_approve=True)

    outputs = tf.output(json_format=True)
    ip = outputs["ipv4_address"]

    inventory = pyinfra.api.Inventory(([(ip, {"ssh_user": "root"})], {}))
    config = pyinfra.api.Config(
        ssh_key_file=None, ssh_options={"StrictHostKeyChecking": "no"}
    )
    state = pyinfra.api.State(inventory=inventory, config=config)
    connect_all(state)
    add_op(state, server.shell, commands=["uname -a"])
    pyinfra.api.operations.run_ops(state)
