{-# LANGUAGE TemplateHaskell #-}

module Main where

import Data.Char (Char)
import Data.Function (($))
import System.IO (print)

import Language.Haskell.TH

main = print $$( $$(unsafeCodeCoerce $ typedBracketE $ litE $ charL 'a' :: Code Q (Code Q Char)) )
