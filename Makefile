PYTHON ?= python3
VENV ?= .venv

.PHONY: venv test e2e docker-build docker-run k8s-apply k8s-delete

venv:
	$(PYTHON) -m venv $(VENV)
	$(VENV)/bin/pip install -r requirements-dev.txt

test:
	pytest tests/test_unit.py --cov=app --cov-report=term-missing --cov-fail-under=60

e2e:
	BASE_URL=http://127.0.0.1:8000 pytest tests/test_e2e.py -v

docker-build:
	docker build -t devops-demo:local .

docker-run:
	docker run --rm -p 8000:8000 -e APP_VERSION=local devops-demo:local

k8s-apply:
	kubectl apply -f k8s/configmap.yaml
	kubectl apply -f k8s/deployment.yaml
	kubectl apply -f k8s/service.yaml
	kubectl rollout status deployment/devops-demo --timeout=120s

k8s-delete:
	kubectl delete -f k8s/service.yaml
	kubectl delete -f k8s/deployment.yaml
	kubectl delete -f k8s/configmap.yaml
