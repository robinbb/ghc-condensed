{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Unsafe #-}
module Check03 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Check03_B

mainN = do
    let n = mainM 1
    print $ n

