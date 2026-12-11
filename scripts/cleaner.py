import os

def variables(filePath):
# Replace the 'let' keyword with blank space
    with open(filePath, "r") as file:
        content = file.read() # Read the contents into memory
        content = content.replace("let", " ")

    with open(filePath, "w") as file:
        file.write(content)

    print("Variables cleaned\n")

def functions(filePath):
# Replace the 'def' keyword with blank space
    with open(filePath, "r") as file:
        content = file.read() # Read the contents into memory
        content = content.replace("def", " ")

    with open(filePath, "w") as file:
        file.write(content)

    print("Functions cleaned\n")

filePath = input("Enter the full path to your .cmm file: ")
cmdStr = "cp "
cmdStr += filePath
cmdStr += " code.c"

os.system(cmdStr)
os.system("curl -L -O https://raw.githubusercontent.com/exebook/generic-print/main/print.h")

variables("code.c")
functions("code.c")

print("Code cleaned!\n")

os.system("gcc code.c -o main.exe")

os.system("rm code.c print.h")

print("Ready to run!\n")
