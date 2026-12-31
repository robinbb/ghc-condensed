module ShouldCompile where

import Prelude

-- !!! should report the unused pattern variables (an error)
x :: [()]
x = [ () | y <- [] ]

z = do w <- getContents; return ()
