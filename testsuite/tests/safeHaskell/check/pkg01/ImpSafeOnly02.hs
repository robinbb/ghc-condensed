{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module Main where

-- Prelude is Trustworthy; the Safe modules that also export these names
-- would add ghc-internal to the packages this module requires trusted.

import Prelude

import M_SafePkg2

main = do
    putStrLn $ show bigInt

