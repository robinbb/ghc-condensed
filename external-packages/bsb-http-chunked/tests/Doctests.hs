import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.DocTest

main :: IO ()
main = doctest ["-isrc", "Data/ByteString/Builder/HTTP/Chunked.hs"]


