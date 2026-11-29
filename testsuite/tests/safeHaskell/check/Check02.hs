{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Unsafe #-}
module Check02 ( main' ) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import safe Check02_B

main' = do
    let n = mainM 1
    print $ n

