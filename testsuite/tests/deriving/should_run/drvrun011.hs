-- Tests some simple deriving stuff, and built-in instances

module Main( main ) where

import Control.Monad ((>>))
import Prelude (fromInteger, negate)

import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(True))
import Data.Int (Int)
import Data.String (String)
import Text.Read (Read, read)
import Text.Show (Show(show))
import System.IO (print)

data Command = Commit (Maybe String) | Foo | Baz Bool | Boz Int
             deriving (Read,Show)

type T = ([Command], [Command], [Command])
val :: T
val = ([Commit Nothing, Commit (Just "foo")],
       [Foo, Baz True],
       [Boz 3, Boz (-2)])

main = do { print val  ;
            print ((read (show val)) :: T) }

