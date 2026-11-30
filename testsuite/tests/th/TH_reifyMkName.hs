-- #2339

module Foo where

import Control.Monad ((>>), (>>=))

import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Int (Int)
import Text.Show (Show(show))

import System.IO
import Language.Haskell.TH

type C = Int

$(do
  a <- reify $ mkName "C"
  runIO $ hPutStrLn stderr (show a)
  return []
  )
