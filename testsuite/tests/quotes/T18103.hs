{-# LANGUAGE TemplateHaskellQuotes #-}
module T18103 where

import Prelude

import Language.Haskell.TH

ex :: IO [Dec]
ex = [d| foo x = x |]
