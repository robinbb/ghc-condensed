{-# OPTIONS_GHC -Wall #-}

module T8149 where

import Data.Bool (Bool(True))
import Prelude (seq)

import Control.Monad.Trans.Writer (WriterT, runWriterT)

foo :: Bool
foo = runWriterT `seq` True

