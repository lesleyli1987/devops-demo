PYTHON ?= python3
VENV ?= .venv
VERSION ?= manual-v1
LOCAL_PORT ?= 18000

.PHONY: venv test e2e docker-build docker-run local-deploy local-verify local-all k8s-apply k8s-delete

venv:
	$(PYTHON) -m venv $(VENV)
	$(VENV)/bin/pip install -r requirements-dev.txt

test:
	$(VENV)/bin/pytest tests/test_unit.py --cov=app --cov-report=term-missing --cov-fail-under=60

e2e:
	BASE_URL=http://127.0.0.1:$(LOCAL_PORT) EXPECTED_VERSION=$(VERSION) $(VENV)/bin/pytest tests/test_e2e.py -v

docker-build:
	docker build -t devops-demo:local .

docker-run:
	docker run --rm -p 8000:8000 -e APP_VERSION=local devops-demo:local

local-deploy:
	docker build -t devops-demo:local .
	minikube image load devops-demo:local
	kubectl apply -f k8s/configmap.yaml
	kubectl apply -f k8s/deployment.yaml
	kubectl apply -f k8s/service.yaml
	kubectl patch configmap devops-demo-config --type merge -p '{"data":{"APP_VERSION":"$(VERSION)"}}'
	kubectl set image deployment/devops-demo devops-demo=devops-demo:local
	kubectl rollout restart deployment/devops-demo
	kubectl rollout status deployment/devops-demo --timeout=120s
	kubectl get pods,svc

local-verify:
	@bash -c 'kubectl port-forward service/devops-demo $(LOCAL_PORT):80 >/tmp/devops-pf.log 2>&1 & PF=$$!; trap "kill $$PF 2>/dev/null || true" EXIT; sleep 5; BASE_URL=http://127.0.0.1:$(LOCAL_PORT) EXPECTED_VERSION=$(VERSION) $(VENV)/bin/pytest tests/test_e2e.py -v'

local-all: local-deploy local-verify

k8s-apply:
	kubectl apply -f k8s/configmap.yaml
	kubectl apply -f k8s/deployment.yaml
	kubectl apply -f k8s/service.yaml

k8s-delete:
	kubectl delete -f k8s/service.yaml --ignore-not-found
	kubectl delete -f k8s/deployment.yaml --ignore-not-found
	kubectl delete -f k8s/configmap.yaml --ignore-not-found
