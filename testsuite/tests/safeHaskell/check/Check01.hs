{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_GHC -fpackage-trust #-}
{-# LANGUAGE Unsafe #-}
module Check01 ( main' ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import safe Check01_B

main' = do
    let n = mainM 1
    print $ n

