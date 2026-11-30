{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE Safe #-}
module Main where

-- Prelude is Trustworthy; the Safe modules that also export these names
-- would add ghc-internal to the packages this module requires trusted.

import Prelude (($), Show(show), putStrLn)

import M_SafePkg5

main = do
    putStrLn $ show bigInt

