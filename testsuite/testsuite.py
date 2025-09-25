#! /usr/bin/env python

from e3.testsuite import Testsuite
import sys
import gnat_testsuite_base
from gnat_testsuite_base.utils import support_path
from e3.fs import sync_tree


class GNATDiagnosticsDriver(gnat_testsuite_base.BaseGNATDriver):
    def run(self):
        # Copy support files
        sync_tree(support_path(), self.test_env["working_dir"], delete=False)

        tests_descr = gnat_testsuite_base.GNATTestDescriptor.from_test_env(
            self.test_env,
            self.env,
        )

        self.compile_and_check_diagnostics(tests_descr)


class GNATRunDriver(gnat_testsuite_base.BaseGNATDriver):
    def run(self):
        # Copy support files
        sync_tree(support_path(), self.test_env["working_dir"], delete=False)

        tests_descr = gnat_testsuite_base.GNATTestDescriptor.from_test_env(
            self.test_env,
            self.env,
        )

        self.run_and_check_exception(tests_descr)


class TemplateGNATTestsuite(Testsuite):
    test_driver_map = {
        "gnat-diagnostics": GNATDiagnosticsDriver,
        "gnat-run": GNATRunDriver,
    }

    def add_options(self, parser):
        parser.add_argument(
            "--rewrite",
            "-r",
            action="store_true",
            help="Rewrite test baselines according to current output.",
        )

        parser.add_argument(
            "--extra-cargs",
            help="Add extra compile flags (-cargs in gprbuild) to all tests.",
        )

    def tear_down(self):
        super().tear_down()
        if self.env.options.rewrite:
            gnat_testsuite_base.apply_rewrite_actions()


if __name__ == "__main__":
    sys.exit(TemplateGNATTestsuite().testsuite_main())
