import Data.Bool (Bool(False, True))
g _ = let a = False
          b = True
          c = (a,b)
      in c
