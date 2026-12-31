{-# LANGUAGE TemplateHaskell #-}
module Main where

import Prelude

import Language.Haskell.TH

main :: IO ()
main = putStrLn $(return $ LitE $ StringL "hello")
