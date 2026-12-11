.PHONY: default docker all clean clean-aux

DOCKER_CMD:=docker run --rm \
	--user $(shell id -u):$(shell id -g) \
	-v $(shell pwd):/workdir \
	texlive/texlive:latest-full \

LATEX:=xelatex --shell-escape
LATEX:=$(DOCKER_CMD) $(LATEX)

MAINDOC=cv
OUTPUT_DIR=out

BASE_ZH=陈希尧-简历
BASE_EN=Xiyao_Chen-CV
BASE_BI=Xiyao_Chen(陈希尧)-CV

BASE_QD_ZH=$(BASE_ZH)-QD
BASE_QR_ZH=$(BASE_ZH)-QR
BASE_QD_EN=$(BASE_EN)-QD
BASE_QD_ZH_EN=$(BASE_BI)-QD-zh+en
BASE_QD_EN_ZH=$(BASE_BI)-QD-en+zh
BASES=$(BASE_QD_ZH) $(BASE_QR_ZH) $(BASE_QD_EN) $(BASE_QD_ZH_EN) $(BASE_QD_EN_ZH)

FLAGS=-output-directory=$(OUTPUT_DIR) \
      -interaction=nonstopmode \
      -file-line-error \
      -halt-on-error

default: all

docker:
	$(DOCKER_CMD) make -j$(shell nproc)

all: $(BASES:%=$(OUTPUT_DIR)/%.pdf)

define build_pdf
$(OUTPUT_DIR)/$(1).pdf: $(MAINDOC).tex src/*.tex Makefile | $(OUTPUT_DIR)
	$(LATEX) $(FLAGS) -jobname="$(1)" "$(2)\input{$$<}"
	find $(OUTPUT_DIR) -name "$(1).*" -not -path "$(OUTPUT_DIR)/$(1).pdf" -delete
	find $(OUTPUT_DIR) -mindepth 1 -type d -delete
endef

$(eval $(call build_pdf,$(BASE_QD_ZH),\def\qd{true}))
$(eval $(call build_pdf,$(BASE_QR_ZH),\def\qr{true}))
$(eval $(call build_pdf,$(BASE_QD_EN),\def\qd{true}\def\english{true}))
$(eval $(call build_pdf,$(BASE_QD_ZH_EN),\def\qd{true}\def\zhen{true}))
$(eval $(call build_pdf,$(BASE_QD_EN_ZH),\def\qd{true}\def\enzh{true}))

$(OUTPUT_DIR):
	mkdir -p $(OUTPUT_DIR)

clean: clean-aux
	rm -rf $(OUTPUT_DIR)
clean-aux:
	find . -name "*.log" -delete
	find . -name "*.bak*" -delete
