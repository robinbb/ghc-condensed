-- Test selectors cannot be used ambiguously


import Prelude  -- prelude-imports: no dump; list the names by hand
data R = MkR { x :: Int, y :: Bool }
data S = MkS { x :: Int }

main = do print (x (MkS 42))
          print (y (MkR 42 42))
