{-# LANGUAGE QuasiQuotes #-}
module B where

import Prelude

import A

foo:: [aquoter|Int|] -> [aquoter|String|]
foo = show
