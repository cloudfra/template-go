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

include Makefile_core.mk

# Programs this project's tests or build run that the template does not ship.
# A project lists them in PROJECT_TOOLS in its own Makefile, above its include
# of Makefile_build.mk, and gives each a rule below it; see "Project tools" in
# README.md. `make tools` installs them, the test and benchmark targets wait
# for them, and they are on PATH, so a test finds a tool by its name.
#
# This file is template-managed: a sync replaces it, so nothing belongs here.
PROJECT_TOOLS ?=

ifneq ($(strip $(PROJECT_TOOLS)),)
SPACE := $(subst ,, )
export PATH := $(subst $(SPACE),:,$(patsubst %/,%,$(dir $(PROJECT_TOOLS)))):$(PATH)
endif
