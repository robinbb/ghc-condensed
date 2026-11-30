import Prelude  -- prelude-imports: no dump; list the names by hand
import Test.Hspec
import WaiAppEmbeddedTest (embSpec)
import WaiAppStaticTest (spec)

main :: IO ()
main = hspec $ spec >> embSpec
