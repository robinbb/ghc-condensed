module MyLibrary where

import Prelude  -- prelude-imports: no dump; list the names by hand

import qualified Data.ByteString.Char8 as C
import Text.PrettyPrint

myLibFunc :: IO ()
myLibFunc = do
    putStrLn (render (text "foo"))
    let text = "myLibFunc installed"
    C.putStrLn $ C.pack text
