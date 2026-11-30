
module T20542 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.String (String)
import Text.Read (Read, read)
import Text.Show (Show(show))

class Foo a b where
    foo :: a -> b

instance {-# OVERLAPPABLE #-} Show a => Foo a String where
    foo = show

instance {-# OVERLAPPING #-} Read b => Foo String b where
    foo = read

bar :: String -> String
bar = foo
