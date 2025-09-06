sudo su
python3 -m venv ~/venv-tornet
source ~/venv-tornet/bin/activate
pip install tornet
tornet --interval 10 --count 0
