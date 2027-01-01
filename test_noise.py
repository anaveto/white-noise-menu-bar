"""python3 test_noise.py: the noise of noise.sh has no seam: where the end meets the beginning, the sound goes on as anywhere else. Needs ffmpeg."""
import array
import os
import subprocess
import tempfile
import unittest

RATE = 48000


class Noise(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with tempfile.TemporaryDirectory() as folder:
            file = os.path.join(folder, "noise.mp3")
            subprocess.run([os.path.join(os.path.dirname(os.path.abspath(__file__)), "noise.sh"), file], check=True)
            raw = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", file, "-map", "0:a", "-af", "pan=mono|c0=c0", "-f", "s16le", "-"],
                                 check=True, capture_output=True).stdout
        cls.sound = array.array("h", raw)

    def loudness(self, samples):
        return (sum(x * x for x in samples) / len(samples)) ** 0.5

    def test_five_minutes(self):
        self.assertAlmostEqual(len(self.sound) / RATE, 300, places=1)

    def test_no_jump_where_the_end_meets_the_beginning(self):
        steps = sorted(abs(a - b) for a, b in zip(self.sound[:10 * RATE], self.sound[1:10 * RATE]))
        self.assertLessEqual(abs(self.sound[0] - self.sound[-1]), steps[int(len(steps) * 0.999)])

    def test_as_loud_at_the_join_as_elsewhere(self):
        usual = self.loudness(self.sound[60 * RATE:70 * RATE])
        for name, part in (("fade", self.sound[-5 * RATE:]), ("end", self.sound[-RATE // 2:]), ("beginning", self.sound[:RATE // 2])):
            with self.subTest(part=name):
                self.assertAlmostEqual(self.loudness(part) / usual, 1, delta=0.15)

    def test_never_too_loud_for_the_file(self):
        self.assertLess(max(abs(x) for x in self.sound), 32767)


if __name__ == "__main__":
    unittest.main()
