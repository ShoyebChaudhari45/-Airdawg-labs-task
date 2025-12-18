#!/bin/bash
set -e

bash solution.sh
pytest -q tests/
