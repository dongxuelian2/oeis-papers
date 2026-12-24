"""Quick checks using the Python standard library.

Regenerates the profile bounds, the infinite-width calculation and the
worked example. For the long calculations this checks totals and coverage
in the included logs. The shell scripts rerun the complete searches.
"""
from pathlib import Path
import subprocess
import sys

def main():
    root=Path(__file__).resolve().parent
    for args in [
        ['rational.py'], ['moments.py'], ['witness.py','--example'], ['tail.py'],
        ['verify.py','proof','records'], ['verify.py','million','million/logs'],
        ['verify.py','audit','million/logs'],
    ]:
        print('Running',*args,flush=True)
        p=subprocess.run([sys.executable,'-B',*args],cwd=root,check=True,
                         stdout=subprocess.PIPE,text=True)
        if args[0] in ('rational.py','moments.py'):
            print(p.stdout.strip().splitlines()[-1])
        else:
            print(p.stdout,end='')
    print('PASS quick checks (long runs: log coverage only)')

if __name__=='__main__':
    main()
