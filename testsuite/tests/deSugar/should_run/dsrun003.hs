-- Tests match on empty field lists

module Main where

import Data.Bool (Bool(False, True))
import Data.String (String)
import Text.Show (Show)
import System.IO (print)

data Person     =  Female {firstName, lastName :: String}
                |  Male   {firstName, lastName :: String}
                deriving (Show)

isFemale (Female{})   =  True
isFemale (Male{})     =  False

main = print (isFemale (Female {firstName = "Jane", lastName = "Smith"}))

