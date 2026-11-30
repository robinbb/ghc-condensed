{-# LANGUAGE TemplateHaskell, TypeFamilies #-}

module T9692 where

import Control.Monad ((>>), (>>=))

import Data.Function (($))
import Control.Monad (Monad(return))
import Data.Int (Int)

import Data.Kind (Type)
import Language.Haskell.TH hiding (Type)
import Language.Haskell.TH.Syntax hiding (Type)
import Language.Haskell.TH.Ppr
import System.IO

class C a where
        data F a (b :: k) :: Type

instance C Int where
        data F Int (x :: Type) = FInt x

$( do info <- qReify (mkName "F")
      runIO $ putStrLn $ pprint info
      runIO $ hFlush stdout
      return [])
