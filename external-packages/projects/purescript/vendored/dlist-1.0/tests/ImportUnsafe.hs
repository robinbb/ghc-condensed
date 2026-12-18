{- ORMOLU_DISABLE -}
{-# LANGUAGE CPP #-}

-- CPP: GHC >= 7.8 for Safe Haskell
{-# LANGUAGE Safe #-}

-----------------------------------------------------------------------------

{-|

This module is declared @Safe@ but imports a module declared @Unsafe@.
Therefore, any attempt to compile this module should fail.

We use @#error@ above just to make it fail for older versions of GHC that did
not support Safe Haskell.

Run this test in the top-level directory with the following command:

> ! ghc tests/ImportUnsafe.hs

-}
{- ORMOLU_ENABLE -}

module ImportUnsafe (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

-----------------------------------------------------------------------------

-- CPP: GHC >= 7.8 for Safe Haskell
import Data.DList.Unsafe ()

main :: IO ()
main = putStrLn "You should not see this message because this module should fail to compile."
