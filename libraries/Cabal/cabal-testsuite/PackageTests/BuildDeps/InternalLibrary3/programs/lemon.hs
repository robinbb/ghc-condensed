import Prelude  -- prelude-imports: no dump; list the names by hand
import Text.PrettyPrint
import MyLibrary
import Data.ByteString ()

main = do
    putStrLn (render (text "foo"))
    myLibFunc
