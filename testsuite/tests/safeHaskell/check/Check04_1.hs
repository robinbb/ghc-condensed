{-# LANGUAGE Unsafe #-}
module Check04_1 ( main' ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import safe Check04_B

main' = do
    let n = mainM 1
    print $ n

