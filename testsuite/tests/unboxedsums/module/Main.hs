{-# LANGUAGE UnboxedSums #-}

module Main where

import Prelude (fromInteger)

import Lib

import Prelude (print, IO)

main :: IO ()
main = do
    print (getInt (flip (# 123 | #)))
