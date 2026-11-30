{-# LANGUAGE OverloadedRecordDot #-}

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import GHC.Records (getField)
import Prelude (fromInteger, fromRational, negate)
import Data.Function (($))
import Data.Int (Int)
import System.IO (print)
data Foo = Foo { foo :: Bar }
data Bar = Bar { bar :: Int }

main = do
  let a = Foo { foo = Bar { bar = 1 }}
  print $ (.foo.bar.baz) a -- Oops, what is baz?
