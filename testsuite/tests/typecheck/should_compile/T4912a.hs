module T4912a where

import Data.String (String)

data TheirData = TheirData

class Foo a where
     foo :: a -> a

class Bar a where
    bar :: a -> String
