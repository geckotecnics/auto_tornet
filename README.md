# auto_tornet
auto_tornet is a tool designed to automate IP rotation via the Tor network. It is available for both Windows and Linux, making it easy to integrate into environments where anonymity or frequent IP changes are required.

# Features Automatic IP rotation through the Tor network

- Cross-platform support (Windows and Linux)

- Lightweight and easy to run with minimal dependencies

# Installation Prerequisites Python 3.7+ installed

- Tor installed and running on your system

- Required Python packages listed in manuals

# Steps 

1. Clone the repository (Linux, for example):

  #bash 
   - git clone https://github.com/yourusername/auto_tornet.git
   - cd auto_tornet


2. Install dependencies:

  #bash
   - pip install -r requirements.txt


3. Make sure the Tor service is running on your machine.

#Usage 
Run the tool with:

  #bash
   - python auto_tornet.py 
Typical options could include (adjust depending on your implementation):

  #bash
   - python auto_tornet.py --interval 60 # Rotate IP every 60 seconds
   - python auto_tornet.py --check # Verify current IP


____________________________________________________________________________________________________________________________________________

License This project is licensed under the Apache-2.0 license. You are free to use, modify, and distribute it with proper attribution to the author

____________________________________________________________________________________________________________________________________________
