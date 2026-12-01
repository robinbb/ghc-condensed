{-# OPTIONS_GHC -XTemplateHaskell #-}

-- #2017

module ShouldCompile where

 import Control.Monad ((>>=))

 import Data.Bool (otherwise)
 import Control.Monad (Monad(return))
 import Data.Eq (Eq((==)))

 $(do e <- [d| f a b
                 | a == b = a
                 | otherwise = b |]
      return e)

