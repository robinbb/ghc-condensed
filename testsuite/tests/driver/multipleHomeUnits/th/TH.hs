{-# LANGUAGE TemplateHaskell #-}
module TH where

import Data.Function ((.))
import Control.Monad (Monad((>>), (>>=)))
import System.IO (readFile)

import Language.Haskell.TH.Syntax
import System.Directory
import System.FilePath

th = $(makeRelativeToProject "data" >>= runIO . readFile >> [| () |])
