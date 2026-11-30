module GetFileSize where
import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)
import Prelude ()
import System.Directory.Internal.Prelude
import System.Directory.OsPath
import TestUtils ()
import Util (TestEnv)
import qualified Util as T

main :: TestEnv -> IO ()
main _t = do

  writeFile "emptyfile" ""
  writeFile "testfile" string

  T.expectEq _t () 0 =<< getFileSize "emptyfile"
  T.expectEq _t () (fromIntegral (length string)) =<< getFileSize "testfile"

  where
    -- Annotated because this compiler has no monomorphism restriction:
    -- under OverloadedStrings the binding would generalise and its
    -- length would be ambiguous.
    string :: String
    string = "The quick brown fox jumps over the lazy dog."
