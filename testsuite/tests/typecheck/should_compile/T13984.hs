{-# LANGUAGE TemplateHaskell #-}
module Panic where

import Control.Monad ((>>=))

import Data.Function (($))
import Control.Applicative (Applicative(pure))
import System.IO (IO)

import Language.Haskell.TH

expr :: IO Exp
expr = runQ $ do
  name <- newName "foo"
  [| do $(varP name) <- pure (); pure () |]
