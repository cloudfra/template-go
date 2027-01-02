# Copyright 2026 Cloudfra
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

# The npm package of a project's web front end, and the `web` and `test-web`
# targets built from it. Include this after setting WEB_DIR and before
# Makefile_build.mk, so test-web is among the test rule's prerequisites when
# that rule is read; it is opt-in, so `make test` runs the web suite only in
# a project that includes it.
#
# A project that embeds the built page in its binaries (with go:embed) names
# the files the build produces in its own Makefile and joins them to ASSETS,
# so every binary and `make assets` build the page first; what `npm run
# build` produces varies too much between projects to name it here.

NPM = npm

# npm ci takes its flags from here. --ignore-scripts keeps packages from
# running code at install time; esbuild, the bundler these pages tend to
# use, still works because it runs from its platform package rather than
# from its install script.
NPM_CI_FLAGS ?= --ignore-scripts --no-audit --no-fund

WEB_DIR ?= web

# Stands for node_modules, which is too big and too restless for a make
# prerequisite. npm ci deletes node_modules before rebuilding it, so after
# anything that touched the package files this is missing until the recipe
# below writes it.
WEB_NODE_MODULES = $(WEB_DIR)/node_modules/.npm-ci.stamp

$(WEB_NODE_MODULES): $(WEB_DIR)/package.json $(WEB_DIR)/package-lock.json
	cd "$(WEB_DIR)" && $(NPM) ci $(NPM_CI_FLAGS)
	mkdir -p "$(dir $@)"
	touch "$@"

web: $(WEB_NODE_MODULES)
	cd "$(WEB_DIR)" && $(NPM) run --silent build

test-web: $(WEB_NODE_MODULES)
	cd "$(WEB_DIR)" && $(NPM) test --silent

EXTRA_TEST_TARGETS += test-web

# This is included before Makefile_build.mk, so its first rule would become
# what a bare `make` builds. Leave that to the makefile included next, as
# before.
.DEFAULT_GOAL :=

.PHONY: web test-web
