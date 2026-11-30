{-# LANGUAGE OverloadedRecordDot #-}

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import GHC.Records (getField)
import Prelude (fromInteger, fromRational, negate)
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show)
import Prelude (undefined)
data Foo = Foo { foo :: Int } deriving Show

main = do
  let a = Foo { foo = 42 }
  let _ = a.foo :: String -- Type error. Does a.foo get underlined?
  undefined
