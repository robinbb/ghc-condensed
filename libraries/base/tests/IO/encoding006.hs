-- Characters that an encoding lacks, in the encodings base leaves to iconv.
-- Some iconvs replace such a character and only count it, musl's by a '*':
-- see Note [Substituting iconvs] in GHC.Internal.IO.Encoding.Iconv.

import Prelude
import Control.Exception (IOException, try)
import Control.Monad (forM_)
import System.IO

modes :: [String]
modes = ["", "//IGNORE", "//TRANSLIT", "//ROUNDTRIP"]

-- What a file holds after writing the text to it in the encoding
encoded :: String -> String -> IO (Either IOException String)
encoded name text = try $ do
  enc <- mkTextEncoding name
  withFile file WriteMode $ \h -> hSetEncoding h enc >> hPutStr h text
  withBinaryFile file ReadMode hGetContents'
  where file = "encoding006.out"

main :: IO ()
main = do
  -- CP1252 has the euro sign, SHIFT_JIS and ISO-2022-JP the ideograph
  forM_ ["CP1252", "KOI8-R", "SHIFT_JIS", "ISO-2022-JP"] $ \name ->
    forM_ modes $ \mode -> do
      r <- encoded (name ++ mode) "a\x20AC\x5B57\x2603z"
      putStrLn (name ++ mode ++ ": " ++ either show show r)

  -- A byte that decoding escaped comes back
  encoded "CP1252//ROUNDTRIP" "a\xDC81z" >>= print

  -- Long texts, with a missing character at every distance from the end of a
  -- buffer: the call that meets it may end for want of room
  let line c = concat [ replicate n 'x' ++ c | n <- [0 .. 300] ]
  forM_ ["CP1252", "SHIFT_JIS"] $ \name -> do
    ignored <- encoded (name ++ "//IGNORE") (line "\x5B58\x2603")
    kept <- encoded (name ++ "//TRANSLIT") (line "\x2603")
    putStrLn (name ++ ", long: " ++ show (fmap (filter (`elem` "*?")) ignored)
              ++ " " ++ show (fmap (== line "?") kept))
