
module T17469A where

import Data.Bool (Bool)
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show)

data Foo = MkFoo { foo :: String } deriving Show

data FooWithBar = MkFooWithBar { foo :: String, bar :: Bool } deriving Show

data FooWithBarAndBaz = MkFooWithBarAndBaz { foo :: String, bar :: Bool, baz :: Int } deriving Show
