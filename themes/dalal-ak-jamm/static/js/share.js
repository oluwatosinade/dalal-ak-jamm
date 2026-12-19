document.addEventListener("click", async (event) => {
  const copyButton = event.target.closest("[data-share-copy]");
  const nativeButton = event.target.closest("[data-share-url]");

  async function copyLink(url, button) {
    try {
      await navigator.clipboard.writeText(url);
      button.textContent = "Copied!";
    } catch {
      window.prompt("Copy this article link:", url);
    }

    setTimeout(() => {
      button.textContent = button.dataset.originalText;
    }, 2000);
  }

  if (copyButton) {
    copyButton.dataset.originalText = "Copy link";
    await copyLink(copyButton.dataset.shareCopy, copyButton);
  }

  if (nativeButton) {
    const title = nativeButton.dataset.shareTitle;
    const url = nativeButton.dataset.shareUrl;

    if (navigator.share && window.isSecureContext) {
      try {
        await navigator.share({ title, url });
      } catch (error) {
        if (error.name !== "AbortError") {
          console.error("Sharing failed:", error);
        }
      }
    } else {
      nativeButton.dataset.originalText = "Share";
      await copyLink(url, nativeButton);
    }
  }
});
