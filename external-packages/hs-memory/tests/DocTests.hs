import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.DocTest

main :: IO ()
main = doctest
    [ "-iData"
    , "-fobject-code"
    , "-DWITH_BYTESTRING_SUPPORT"
    , "Data/ByteArray/Encoding.hs"
    ]
