{-# LANGUAGE TemplateHaskell #-}

module T9262 where

import Prelude

import Language.Haskell.TH
import System.IO

$(do insts <- reifyInstances ''Eq [ListT `AppT` VarT (mkName "a")]
     runIO $ putStrLn $ pprint insts
     runIO $ hFlush stdout
     return [] )
