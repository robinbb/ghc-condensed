
{-# LANGUAGE TemplateHaskell #-}

module Main where

import System.IO (IO, putStrLn)

import TH_Depends_External (loadStringFromFile)

main :: IO ()
main = putStrLn $loadStringFromFile
