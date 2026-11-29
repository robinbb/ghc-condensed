import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified Data.ByteString.Char8 as C

main = do
    let text = "lemon"
    C.putStrLn $ C.pack text
