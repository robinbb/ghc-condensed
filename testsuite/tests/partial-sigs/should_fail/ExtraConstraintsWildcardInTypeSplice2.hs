{-# LANGUAGE TemplateHaskell, PartialTypeSignatures  #-}
module ExtraConstraintsWildcardInTypeSplice2 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.String (String)
import Text.Show (Show(show))

import Language.Haskell.TH.Lib (wildCardT)

show' :: $(wildCardT) => a -> String
show' x = show x
