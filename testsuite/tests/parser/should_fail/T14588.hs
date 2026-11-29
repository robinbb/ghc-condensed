{-# LANGUAGE Haskell2010 #-}
module T14588 where

import Prelude  -- prelude-imports: no dump; list the names by hand

main = print (let !x = 1 + 2 in x)
