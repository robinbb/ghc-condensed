{-# LANGUAGE TemplateHaskell #-}
module T23405 (test) where

import Control.Monad (Monad((>>=)))
import System.IO (IO, print)
import Prelude (Double, seq)

import Language.Haskell.TH

test :: IO ()
test = do
  let s = $(getDoc (DeclDoc ''Double) >>= \doc -> [|doc|])
  print (s `seq` ())


