{-# LANGUAGE Haskell2010 #-}
module TcFail209a where

import Prelude  -- prelude-imports: no dump; list the names by hand

g :: ((Show a, Num a), Eq a) => a -> a
g = undefined
