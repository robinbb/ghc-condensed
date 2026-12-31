
{-# LANGUAGE TemplateHaskell #-}

module Main where

import Prelude

import TH_Depends_External (loadStringFromFile)

main :: IO ()
main = putStrLn $loadStringFromFile
