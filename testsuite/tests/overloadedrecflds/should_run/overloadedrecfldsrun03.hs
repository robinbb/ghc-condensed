-- Test that duplicate record fields can be used along with
-- TypeFamilies (with selectors only if unambiguous)

 module Main where

import Control.Monad ((>>))
import Data.Bool (Bool(False, True))
import Data.Int (Int)
import System.IO (print)
data family F a

data instance F Int  = MkFInt  { foo :: Int }
data instance F Bool = MkFBool { bar :: Bool, baz :: Bool }


data family G a

data instance G Int = MkGInt { foo :: Int }
data instance G Bool = MkGBool { bar :: Bool }

x = MkFBool { bar = False, baz = True }

y :: F Bool
y = x { bar = True, baz = baz x } -- only F Bool has baz

get_bar MkFBool{bar=bar} = bar

main = do print (baz y)
          print (get_bar y)
