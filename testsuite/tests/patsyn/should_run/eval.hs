{-# LANGUAGE PatternSynonyms #-}
module Main where

import Control.Monad ((>>))

import Data.Bool (Bool(False, True))
import Data.Function ((.))
import Control.Monad (mapM_)
import System.IO (print, putStrLn)

pattern P x y <- [x, y]

f (P True True) = True
f _             = False

g [True, True] = True
g _            = False


main = do
    mapM_ (print . f) tests
    putStrLn ""
    mapM_ (print . g) tests
  where
    tests = [ [True, True]
            , [True, False]
            , [True, True, True]
            -- , False:undefined
            ]
