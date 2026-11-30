
{-# LANGUAGE TemplateHaskell #-}

module Foo where

import Control.Monad ((>>), (>>=))

import Data.Maybe (Maybe(Nothing))
import Data.Function (const, ($))
import Control.Monad (Monad(return))
import Data.Eq (Eq((==)))

import Language.Haskell.TH
import Language.Haskell.TH.Quote
import System.IO

$( do u1 <- runQ (dataToExpQ (const Nothing) ())
      u2 <- runQ [| () |]
      runIO $ print (u1 == u2)
      runIO $ hFlush stdout
      return []
 )
