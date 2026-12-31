{-# LANGUAGE TemplateHaskell #-}
module T12646 where

import Prelude

import Language.Haskell.TH hiding (Type)
import System.IO
import Data.Kind (Type)

type F :: k -> Type
type family F a where
    F (_ :: Type -> Type) = Int
    F (_ :: _) = Char

$(do info <- reify ''F
     runIO $ putStrLn $ pprint info
     runIO $ hFlush stdout
     return [])
