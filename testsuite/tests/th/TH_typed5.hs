{-# LANGUAGE TemplateHaskell #-}

module Main where

import Control.Monad ((>>))

import Data.Function (id, ($))
import Data.Functor (Functor(fmap))
import Control.Monad ((=<<))
import System.IO (putStrLn)

import Language.Haskell.TH
import Language.Haskell.TH.Ppr

main = do
    putStrLn =<< fmap pprint (typedSpliceE $ typedBracketE [| 'z' |])
    putStrLn =<< fmap pprint (typedSpliceE $ appE [| id |] (typedBracketE [| 'z' |]))
