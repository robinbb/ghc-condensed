module Main where
-- Test that unambiguous constructions remain valid when
-- datatypes share field names


import Prelude (fromInteger)
import Data.Bool (Bool(False, True), not)
import Data.Function (id)
import Data.Int (Int)
import Text.Show (Show)
import System.IO (print)
data S = MkS { x :: Int }
  deriving Show

data T = MkT { x :: Bool, y :: Bool -> Bool, tField :: Bool }

data U a = MkU { x :: a, y :: a }

-- Construction is unambiguous
s = MkS { x = 42 }
t = MkT { x = True, y = id, tField = False }

-- Pattern matching is unambiguous
get_x MkS{x=x} = x

-- Resolving ambiguous monomorphic updates by their fields
a = t { x = False, y = not, tField = True } -- only T has all these fields

-- An update that only its type disambiguates is an error
-- (overloadedrecfldsfail06), so this value is built instead
b = MkS { x = 3 }

-- Unambiguous selectors are in scope normally
z = tField t

main = print (get_x b)
