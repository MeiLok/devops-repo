
Date    Commit  By      Error/Warning Message 
9 Oct   d96e4c8 MxxLxx  Check failure on line 10 in .github/workflows/build-test-pipleline.yml

9 Oct  d96e4c8  MxxLxx  In scripts/build.sh line 2:
                         echo $? 
                        ^-- SC2320 (warning): This $? refers to echo/printf, not a previous command. Assign to variable to avoid it being overwritten.

23 Oct  bb28ab2  MxxLxx In scripts/build.sh line 2:
                        echo $? 
                        ^-- SC2320 (warning): This $? refers to echo/printf, not a previous command. Assign to variable to avoid it being overwritten.