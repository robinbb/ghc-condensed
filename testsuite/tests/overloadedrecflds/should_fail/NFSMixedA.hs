{-# LANGUAGE NoFieldSelectors #-}
module NFSMixedA where
import Prelude (fromInteger)
import Data.Int (Int)
import Data.String (String)
data Foo = Foo { foo :: Int, bar :: String }
data Bar = Bar { foo :: Int, bar' :: String }

foo :: Int
foo = 0
