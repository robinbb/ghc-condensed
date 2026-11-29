{-# LANGUAGE TemplateHaskell #-}
module T23525 where

import Data.Function (($))
import Control.Monad (sequence)

import Language.Haskell.TH

$(sequence [withDecDoc "doc string" $ tySynD (mkName ">-:") [] [t| () |]])
