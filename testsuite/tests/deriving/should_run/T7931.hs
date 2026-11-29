{-# LANGUAGE StandaloneDeriving #-} 
module Main where 
 
import Text.Read (Read, read)
import Text.Show (Show)
import System.IO (print)

data A 
deriving instance Read A 
deriving instance Show A 
 
main = print (read "[]" :: [A])
-- Should successfully read the empty list

