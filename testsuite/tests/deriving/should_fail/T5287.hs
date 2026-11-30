{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE UndecidableInstances #-}
module Bug where
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)
import Data.Bool (Bool)
import Data.Int (Int)
import Text.Read (Read)
class A a oops
data D d = D d

instance A a oops => Read (D a)
-- Actually this instance is ambiguous 
-- and is now rightly rejected

data E e = E (D e) deriving Read

instance A Int Bool


