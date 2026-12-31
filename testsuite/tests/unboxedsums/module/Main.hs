{-# LANGUAGE UnboxedSums #-}

module Main where

import Prelude hiding (flip)

import Lib

main :: IO ()
main = do
    print (getInt (flip (# 123 | #)))
