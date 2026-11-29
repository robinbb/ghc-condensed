{-# LANGUAGE TemplateHaskell #-}
module SelfRecomp02 where

import Control.Monad (Monad((>>)))
import System.IO (print)

import Language.Haskell.TH.Syntax

main = $(addDependentFile "SelfRecomp02.hs" >> [| print () |])
