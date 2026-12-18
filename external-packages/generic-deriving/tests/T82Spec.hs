{-# LANGUAGE CPP #-}
{-# LANGUAGE TemplateHaskell #-}


module T82Spec (main, spec) where

import Control.Monad (Monad(return))
import System.IO (IO)

import Test.Hspec

import Generics.Deriving.TH
import GHC.Exts (RuntimeRep, TYPE)

data Code m (a :: TYPE (r :: RuntimeRep)) = Code
$(deriveAll0And1 ''Code)

main :: IO ()
main = hspec spec

spec :: Spec
spec = return ()
