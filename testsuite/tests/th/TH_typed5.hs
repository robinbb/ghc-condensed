{-# LANGUAGE TemplateHaskell #-}

module Main where

import Prelude

import Language.Haskell.TH

main = do
    putStrLn =<< fmap pprint (typedSpliceE $ typedBracketE [| 'z' |])
    putStrLn =<< fmap pprint (typedSpliceE $ appE [| id |] (typedBracketE [| 'z' |]))
