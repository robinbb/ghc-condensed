module Features
       ( features
       ) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Test.Tasty

import qualified Features.Feature80
import qualified Features.Feature150

features :: [TestTree]
features =
    [ Features.Feature80.main
    , Features.Feature150.main
    ]
