{-# LANGUAGE QuasiQuotes #-}
module B where

import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))

import A

foo:: [aquoter|Int|] -> [aquoter|String|]
foo = show
