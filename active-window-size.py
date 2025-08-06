import pygetwindow as gw

def get_window_size(title):
    # Get all matching windows by name
    windows = [win for win in gw.getWindowsWithTitle(title) if win is not None]

    if windows:
        win = windows[0]  # Grab the first matching window
        return {"Width": win.width, "Height": win.height}
    else:
        return "Window not found"

window_title = "Basic3DTest"  # Replace with the actual window title
size = get_window_size(window_title)
print(size)

