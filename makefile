SRC = index

all: test $(SRC).html

$(SRC).html: $(SRC).pmd
	uvx --python=3.8 --with-requirements requirements.txt pweave --format=md2html $(SRC).pmd
	# Hack to remove padding from first line of code blocks
	sed -i -e "s/padding: 2px 4px//g" $(SRC).html

$(SRC).md: $(SRC).pmd
	uvx --python=3.8 --with-requirements requirements.txt pweave --format=pandoc $(SRC).pmd

$(SRC).py: $(SRC).pmd
	uvx --python=3.8 --with-requirements requirements.txt --from pweave ptangle $(SRC).pmd

$(SRC).pdf: $(SRC).html
	chromium-browser --headless --print-to-pdf=$(SRC).pdf $(SRC).html
	
run: $(SRC).py
	uv run --python 3.8 --with-requirements requirements.txt $(SRC).py

test: $(SRC).py
	cat testhead.py $(SRC).py > $(SRC)-test.py
	
	#python3 -m doctest $(SRC)-test.py

clean:
	rm -f $(SRC).pdf $(SRC).md $(SRC).py $(SRC)-test.py $(SRC).html
	rm -rf figures
	rm -rf __pycache__