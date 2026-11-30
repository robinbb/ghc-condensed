{-# LANGUAGE TemplateHaskell #-}

module Main where

import Control.Monad ((>>))

import Data.Function (id, ($))
import System.IO (print)

import Language.Haskell.TH

-- test parenthesis around splice
main = do
    print $( typedSpliceE $ typedBracketE [| 'z' |] )
    print $( typedSpliceE $ appE [| id |] (typedBracketE [| 'z' |]) )
