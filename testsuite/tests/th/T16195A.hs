{-# LANGUAGE TemplateHaskell #-}
module T16195A where

import Control.Monad (Monad(return))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO)

import Language.Haskell.TH

foo :: Code Q (IO ())
foo = [|| return () ||]

showC :: Code Q (() -> String)
showC = [|| show ||]

unitC :: Code Q ()
unitC = [|| () ||]
