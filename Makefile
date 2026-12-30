.PHONY: data train index serve test lint all

data:
	python -m birdcoach.data.build

train:
	python -m birdcoach.models.trainer

index:
	python -m birdcoach.rag.index

serve:
	uvicorn birdcoach.api.main:app --host 0.0.0.0 --port 8000

lint:
	ruff check birdcoach tests
	ruff format --check birdcoach tests
	mypy --strict birdcoach

test: lint
	pytest

all: data train index test